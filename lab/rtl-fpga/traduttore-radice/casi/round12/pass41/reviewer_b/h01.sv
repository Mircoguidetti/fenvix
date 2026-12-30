`timescale 1ns/1ps
module h01 #(parameter string MODE="FAST", parameter W=16, parameter TECH="ASIC")(input logic clk, rst_n, input logic v, r, input logic [W-1:0] d, output logic [W-1:0] q, output logic [7:0] n, output logic x);
 localparam int L = $rtoi($ln(W)/$ln(2)+0.5); localparam int S = int'(1.5*W); localparam real SC = 0.75; localparam logic [15:0] QK = 16'($rtoi(SC*(1<<14)));
 generate if (MODE == "FAST") begin : f always_ff @(posedge clk) q <= #1 d + QK; end else begin : s always_ff @(posedge clk) q <= #1 d - S; end endgenerate
 if (TECH == "FPGA") assign x = ^q; else assign x = &q[L-1:0];
 always @(posedge clk or negedge rst_n) if (!rst_n) n <= #1 8'd0; else if (v & r) begin n <= #1 n + 1'b1; $display("x %d", n); end
 property p; @(posedge clk) disable iff (!rst_n) v && !r |=> v; endproperty
 a1: assume property (p) else $error("drop"); c1: cover property (@(posedge clk) v ##1 r); a2: assert property (@(posedge clk) disable iff (!rst_n) $rose(v) |-> ##[1:3] $stable(d) or 1'b1);
 initial begin assert (W > 4) else $fatal(1, "W"); end final $display("end");
endmodule
