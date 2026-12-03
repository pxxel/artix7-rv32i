`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:15:53 AM
// Design Name: 
// Module Name: basys3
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


module basys3(
    input wire clk,
    input wire [15:0] sw,
    input wire btnc,
    input wire btnu,
    input wire btnd,
    input wire btnl,
    input wire btnr,
    input wire rx, //from pc
    output wire tx, //to pc
    output wire [15:0] led,
    output reg [6:0] seg,
    output reg [3:0] dig_sel
);
    
    reg [15:0] sw_sync0;
    reg [15:0] sw_sync1;
    reg [4:0] btn_sync0;
    reg [4:0] btn_sync1;
    
    wire [4:0] btns = {btnc, btnu, btnd, btnl, btnr};
    
    always @(posedge clk) begin
        sw_sync0 <= sw;
        sw_sync1 <= sw_sync0;
        btn_sync0 <= btns;
        btn_sync1 <= btn_sync0;
    end
    
    wire rst = btn_sync1[4];
    
    wire [15:0] seven_seg_val;
    wire [31:0] db_pc;
    wire [31:0] db_alu;
    
    //temp
    wire [7:0] uart_tx_data;
    wire uart_tx_start;
    assign tx = 1'b1;
    
    cpu u_cpu (
        .clk (clk),
        .rst (rst),
        .sw (sw_sync1),
        .btn (btn_sync1),
        .led (led),
        .seven_seg (seven_seg_val),
        .uart_rx_data (8'd0), //temp
        .uart_rx_valid (1'b0), //temp
        .uart_tx_busy (1'b0), //temp
        .uart_tx_data (uart_tx_data),
        .uart_tx_start (uart_tx_start),
        .db_pc (db_pc),
        .db_alu (db_alu)
    );
    
    
    reg [19:0] refresh_ctr;
    
    always @(posedge clk) begin
        if (rst) refresh_ctr <= 20'd0;
        else refresh_ctr <= refresh_ctr + 20'd1;
    end
    
    wire [1:0] active_digit = refresh_ctr[19:18];
    reg [3:0] hex;
    
    always @(*) begin
        case (active_digit)
            2'b00: begin
                dig_sel = 4'b1110;
                hex = seven_seg_val[3:0];
            end
            2'b01: begin
                dig_sel = 4'b1101;
                hex = seven_seg_val[7:4];
            end
            2'b10: begin
                dig_sel = 4'b1011;
                hex = seven_seg_val[11:8];
            end
            2'b11: begin
                dig_sel = 4'b0111;
                hex = seven_seg_val[15:12];
            end
        endcase
    end
    
    always @(*) begin
        case (hex)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
        endcase
    end
endmodule
