`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2026 02:12:15 AM
// Design Name: 
// Module Name: mem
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


module mem(
    input wire clk,
    input wire mem_write,
    input wire [3:0] byte_enable,
    input wire [31:0] addr,
    input wire [31:0] write_data,
    output reg [31:0] read_data
);

    reg [31:0] ram [0:4095];
    wire [11:0] word_addr = addr[13:2];
    
    always @(posedge clk) begin
        if (mem_write) begin
            if (byte_enable[0]) ram[word_addr][7:0] <= write_data[7:0];
            if (byte_enable[1]) ram[word_addr][15:8] <= write_data[15:8];
            if (byte_enable[2]) ram[word_addr][23:16] <= write_data[23:16];
            if (byte_enable[3]) ram[word_addr][31:24] <= write_data[31:24];
        end
        
        read_data <= ram[word_addr];
    end

endmodule
