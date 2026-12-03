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
    
    initial begin
        ram[0] = 32'h80000537; // 0x00: lui  x10, 0x80000       (x10 = 0x80000000 MMIO base)
        ram[1] = 32'h00452583; // 0x04: lw   x11, 4(x10)       (read switches from 0x80000004)
        ram[2] = 32'h00B52023; // 0x08: sw   x11, 0(x10)       (write LEDs at 0x80000000)
        ram[3] = 32'h00B52423; // 0x0C: sw   x11, 8(x10)       (write 7-seg at 0x80000008)
        ram[4] = 32'hFF5FF06F; // 0x10: jal  x0, -12           (loop back to 0x04)
    end
    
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
