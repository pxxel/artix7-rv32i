`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 12:34:36 PM
// Design Name: 
// Module Name: cpu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module cpu(
    input wire clk,
    input wire rst,
    output wire [31:0] db_pc,
    output wire [31:0] db_alu
);
    
    reg [31:0] pc;
    reg [31:0] old_pc;
    reg [31:0] ir;
    reg [31:0] reg_a;
    reg [31:0] reg_b;
    reg [31:0] alu_out;
    
    assign db_pc = pc;
    assign db_alu = alu_out;
    
    wire [6:0] opcode = ir[6:0];
    wire [4:0] rd_addr = ir[11:7];
    wire [2:0] funct3 = ir[14:12];
    wire [4:0] rs1_addr = ir[19:15];
    wire [4:0] rs2_addr = ir[24:20];
    wire funct7_5 = ir [30];
    
    wire pc_write;
    wire ir_write;
    wire mem_write;
    wire reg_write;
    wire addr_src;
    wire [1:0] alu_src_a;
    wire [1:0] alu_src_b;
    wire [1:0] wb_src;
    wire [3:0] alu_ctrl;
    
    wire [31:0] imm_ext;
    wire [31:0] rs1_data;
    wire [31:0] rs2_data;
    wire [31:0] alu_result;
    wire alu_zero;
    wire [31:0] mem_read_data;
    
    
    fsm u_fsm (
        .clk (clk),
        .rst (rst),
        .opcode (opcode),
        .funct3 (funct3),
        .funct7_5 (funct7_5),
        .alu_zero (alu_zero),
        .alu_result (alu_result),
        .pc_write (pc_write),
        .ir_write (ir_write),
        .mem_write (mem_write),
        .reg_write (reg_write),
        .addr_src (addr_src),
        .alu_src_a (alu_src_a),
        .alu_src_b (alu_src_b),
        .wb_src (wb_src),
        .alu_ctrl (alu_ctrl)
    );
    
    reg [31:0] wb_data;
    
    regfile u_regfile (
        .clk (clk),
        .rst (rst),
        .reg_write (reg_write),
        .src1 (rs1_addr),
        .src2 (rs2_addr),
        .dst (rd_addr),
        .dst_data (wb_data),
        .src1_data (rs1_data),
        .src2_data (rs2_data)
    );
    
    imm_gen u_imm_gen (
        .ir (ir),
        .imm_ext (imm_ext)
    );
    
    reg [31:0] src_a;
    reg [31:0] src_b;
    
    always @(*) begin
        case (alu_src_a)
            2'b00: src_a = pc;
            2'b01: src_a = old_pc;
            2'b10: src_a = reg_a;
            default: src_a = 32'd0;
        endcase
        
        case (alu_src_b)
            2'b00: src_b = reg_b;
            2'b01: src_b = imm_ext;
            2'b10: src_b = 32'd4;
            default: src_b = 32'd0;
        endcase
    end
    
    alu u_alu (
        .op_a (src_a),
        .op_b (src_b),
        .alu_ctrl (alu_ctrl),
        .result (alu_result),
        .zero (alu_zero)
    );
    
    wire [31:0] mem_addr = addr_src ? alu_out : pc;
    reg [3:0] byte_en;
    reg [31:0] mem_write_data;
    reg [31:0] load_data;
    
    always @(*) begin
        if (funct3 == 3'b000) begin
            byte_en = 4'b0001 << alu_out[1:0];
            mem_write_data = reg_b << (alu_out[1:0] * 8);
        end else begin
            byte_en = 4'b1111;
            mem_write_data = reg_b;
        end
    end
    
    mem u_mem (
        .clk (clk),
        .mem_write (mem_write),
        .byte_enable (byte_en),
        .addr (mem_addr),
        .write_data (mem_write_data),
        .read_data (mem_read_data)
    );
    
    wire [7:0] selected_byte = mem_read_data >> (alu_out[1:0] * 8);
    
    always @(*) begin
        case (funct3)
            3'b000: load_data = {{24{selected_byte[7]}}, selected_byte};
            3'b100: load_data = {24'd0, selected_byte};
            default: load_data= mem_read_data;
        endcase
    end
    
    always @(*) begin
        case (wb_src)
            2'b00: wb_data = alu_out;
            2'b01: wb_data = load_data;
            2'b10: wb_data = pc;
            default: wb_data = 32'd0;
        endcase
    end
    
    
    
    reg [31:0] next_pc;
    always @(*) begin
        if (alu_src_a == 2'b00 && alu_src_b == 2'b10)
            next_pc = alu_result;
        else if (opcode == 7'b1100111)
            next_pc = alu_out & ~32'd1;
        else
            next_pc = alu_out;
    end
                       
    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'd0;
            old_pc <= 32'd0;
            ir <= 32'd0;
            reg_a <= 32'd0;
            reg_b <= 32'd0;
            alu_out <= 32'd0;
        end else begin
            if (pc_write) pc <= next_pc;
            if (ir_write) begin
                ir <= mem_read_data;
                old_pc <= pc - 32'd4;
            end
            reg_a <= rs1_data;
            reg_b <= rs2_data;
            alu_out <= alu_result;
        end
    end
    
endmodule
