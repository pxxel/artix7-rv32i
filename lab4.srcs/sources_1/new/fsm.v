`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 09:37:51 AM
// Design Name: 
// Module Name: fsm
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


module fsm (
    input wire clk,
    input wire rst,
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire funct7_5,
    input wire alu_zero,
    input wire [31:0] alu_result,
    
    output reg pc_write,
    output reg ir_write,
    output reg mem_write,
    output reg reg_write,
    output reg addr_src, // 0 = pc, 1 = alu_out
    output reg [1:0] alu_src_a, //00 = pc, 01 = old_pc, 10 = reg_a
    output reg [1:0] alu_src_b, //00 = reg_b, 01 = imm_ext, 10 = 4
    output reg [1:0] wb_src, // 00 = alu_out, 01 = mem_data, 10 = pc
    output reg [3:0] alu_ctrl
);
    //states
    localparam S_FETCH = 3'd0;
    localparam S_FETCH_WAIT = 3'd1;
    localparam S_DECODE = 3'd2;
    localparam S_EXECUTE = 3'd3;
    localparam S_MEM = 3'd4;
    localparam S_WB = 3'd5;
    
    localparam OP_R_TYPE = 7'b0110011;
    localparam OP_I_TYPE = 7'b0010011;
    localparam OP_LOAD = 7'b0000011;
    localparam OP_STORE = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_LUI = 7'b0110111;
    localparam OP_AUIPC = 7'b0010111;
    localparam OP_JAL = 7'b1101111;
    localparam OP_JALR = 7'b1100111;
    
    reg [2:0] state, next_state;
    reg branch;
    
    always @(posedge clk) begin
        if (rst) state <= S_FETCH;
        else state <= next_state;
    end
    
    always @(*) begin
        case (funct3)
            3'b000: branch = alu_zero; //BEQ
            3'b001: branch = ~alu_zero; //BNE
            3'b100: branch = alu_result[0]; //BLT
            3'b101: branch = ~alu_result[0]; //BGE
            3'b110: branch = alu_result[0];
            3'b111: branch = ~alu_result[0];
            default: branch = 1'b0;
        endcase
    end
    
    always @(*) begin
        next_state = S_FETCH;
        pc_write = 1'b0;
        ir_write = 1'b0;
        mem_write = 1'b0;
        reg_write = 1'b0;
        addr_src = 1'b0;
        alu_src_a = 2'b00;
        alu_src_b = 2'b00;
        wb_src = 2'b00;
        alu_ctrl = 4'b0000;
        
        case (state)
            S_FETCH: begin
                //request instruction from PC
                addr_src = 1'b0;
                //increment PC
                alu_src_a = 2'b00;
                alu_src_b = 2'b10;
                alu_ctrl = 4'b0000;
                pc_write = 1'b1;
                next_state = S_FETCH_WAIT;
            end
            
            S_FETCH_WAIT: begin
                ir_write = 1'b1;
                next_state = S_DECODE;
            end
            
            S_DECODE: begin
                //compute branch/JAL target
                alu_src_a = 2'b01;
                alu_src_b = 2'b01;
                alu_ctrl = 4'b0000;
                next_state = S_EXECUTE;
            end
            
            S_EXECUTE: begin
                case (opcode)
                    OP_R_TYPE: begin
                        alu_src_a = 2'b10; //RegA
                        alu_src_b = 2'b00; //RegB
                        alu_ctrl = {funct7_5, funct3};
                        next_state = S_WB;
                    end
                    
                    OP_I_TYPE: begin
                        alu_src_a = 2'b10; //RegA
                        alu_src_b = 2'b01; //imm_ext
                        alu_ctrl = (funct3 == 3'b101) ? {funct7_5, funct3} : {1'b0, funct3};
                        next_state = S_WB;
                        
                    end
                    
                    OP_LOAD, OP_STORE: begin
                        alu_src_a = 2'b10;
                        alu_src_b = 2'b01;
                        alu_ctrl = 4'b0000;
                        next_state = S_MEM;
                    end
                    
                    OP_BRANCH: begin
                        alu_src_a = 2'b10;
                        alu_src_b = 2'b00;
                        alu_ctrl = (funct3[2] == 1'b0) ? 4'b1000 : {3'b001, funct3[1]};
                        if (branch) begin
                            // load OldPC + ImmExt from S_DECODE
                            pc_write = 1'b1;
                        end
                        next_state = S_FETCH;
                    end
                    
                    OP_LUI: begin
                        alu_src_b = 2'b01;
                        alu_ctrl = 4'b1111; // pass B
                        next_state = S_WB;
                    end
                    
                    OP_AUIPC: begin
                        alu_src_a = 2'b01;
                        alu_src_b = 2'b01;
                        alu_ctrl = 4'b0000;
                        next_state = S_WB;
                    end
                    
                    OP_JAL: begin
                        pc_write = 1'b1;
                        next_state = S_WB;
                    end
                    
                    OP_JALR: begin
                        alu_src_a = 2'b10; 
                        alu_src_b = 2'b01;
                        alu_ctrl = 4'b0000;
                        next_state = S_WB;
                    end
                    
                    default: next_state = S_FETCH;
                endcase
            end
            
            S_MEM: begin
                addr_src = 1'b1;
                if (opcode == OP_STORE) begin
                    mem_write = 1'b1;
                    next_state = S_FETCH;
                end else begin
                    next_state = S_WB;
                end
            end
            
            S_WB: begin
                reg_write = 1'b1;
                if (opcode == OP_LOAD) begin
                    wb_src = 2'b01;
                end else if (opcode == OP_JAL || opcode == OP_JALR) begin
                    wb_src = 2'b10;
                    if (opcode == OP_JALR) pc_write = 1'b1;
                end else begin
                    wb_src = 2'b00;
                end
                next_state = S_FETCH;
            end
            
            default: next_state = S_FETCH;
        endcase
    end                       
                                       
endmodule
