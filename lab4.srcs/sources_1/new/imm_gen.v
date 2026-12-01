`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 01:29:55 AM
// Design Name: 
// Module Name: imm_gen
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


module imm_gen(
    input wire [31:0] instr,
    output reg [31:0] imm_ext
);

    localparam OPCODE_OP = 7'b0010011; //ADDI, SLTI, ANDI, ORI, XORI, SLLI, SRLI, SRAI
    localparam OPCODE_LOAD = 7'b0000011; // LB, LH, LW, LBU, LHU
    localparam OPCODE_JALR = 7'b1100111;
    localparam OPCODE_STORE = 7'b0100011; // SB, SH, SW
    localparam OPCODE_BRANCH = 7'b1100011; // BEQ, BNE, BLT, BGE, BLTU, BGEU
    localparam OPCODE_LUI = 7'b0110111;
    localparam OPCODE_AUIPC = 7'b0010111;
    localparam OPCODE_JAL = 7'b1101111;
    
    wire [6:0] opcode = instr[6:0];
    
    always @(*) begin
        case (opcode)
            OPCODE_OP,
            OPCODE_LOAD,
            OPCODE_JALR: begin
                imm_ext = {{20{instr[31]}}, instr[31:20]};
            end
            
            OPCODE_STORE: begin
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            
            OPCODE_BRANCH: begin
                imm_ext = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            end
            
            OPCODE_LUI,
            OPCODE_AUIPC: begin
                imm_ext = {instr[31:12], 12'd0};
            end
            
            OPCODE_JAL: begin
                imm_ext = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            end
            
            default: begin
                imm_ext = 32'd0;
            end
        endcase
    end
    
endmodule
