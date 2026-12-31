`timescale 1ns/1ps
`default_nettype none
`define FF(q, d, r) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= r; else q <= d;
module t(input wire clk, rst_n, input wire [7:0] a, output wire [7:0] y); logic [7:0] q /* verilator public */; `FF(q, a, '0) assign y = q; endmodule
`default_nettype wire
