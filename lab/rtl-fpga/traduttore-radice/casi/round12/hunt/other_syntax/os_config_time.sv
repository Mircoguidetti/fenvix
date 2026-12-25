`timescale 1ns/1ps
module os_config_time(input clk, input [7:0] a, output logic [7:0] q); timeunit 1ns; always @(posedge clk) q <= #0.5 a; endmodule
