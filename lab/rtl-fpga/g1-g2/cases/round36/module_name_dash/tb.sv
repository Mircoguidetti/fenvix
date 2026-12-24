`timescale 1ns/1ps
module tb; reg clk=0; reg [7:0] d=8'd5; wire [7:0] q; c dut(.clk(clk),.d(d),.q(q));
initial begin repeat(3) begin #5 clk=1; #5 clk=0; d=d+7; $display("q %0d", q); end $finish; end endmodule
