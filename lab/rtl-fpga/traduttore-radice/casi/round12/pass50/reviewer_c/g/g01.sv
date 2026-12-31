// vendor memory model with specify, notifier, bit write mask, and a wrapper that ties the test pins
`timescale 1ns/1ps
`celldefine
module TS1N_128X32 (CLK, CEB, WEB, BWEB, A, D, Q, RTSEL, SD);
  input CLK, CEB, WEB; input [31:0] BWEB, D; input [6:0] A; output [31:0] Q; input [1:0] RTSEL; input SD;
  reg [31:0] MEMORY [127:0]; reg [31:0] Q_i; reg notif; wire iCEB = CEB | SD; wire check = ~iCEB; integer i; reg [31:0] tmp;
  assign Q = SD ? 32'b0 : Q_i;
  always @(posedge CLK) begin if (!iCEB) begin if (!WEB) begin tmp = MEMORY[A]; for (i = 0; i < 32; i = i + 1) if (!BWEB[i]) tmp[i] = D[i]; MEMORY[A] = tmp; end else Q_i <= MEMORY[A]; end end
  specify
    specparam tCQ = 0.35;
    (posedge CLK => (Q[0] +: 1'bx)) = (tCQ, tCQ);
    $setuphold (posedge CLK &&& check, A, 0.1, 0.05, notif);
    $width (posedge CLK, 0.2, 0, notif);
  endspecify
endmodule
`endcelldefine
module g01 (input clk, rst_n, input v, we, input [6:0] a, input [31:0] d, input [3:0] be, output reg qv, output [31:0] q, output [31:0] sc, input sd);
  wire [31:0] bw; genvar g; generate for (g = 0; g < 4; g = g + 1) begin : b assign bw[8*g+7:8*g] = {8{~be[g]}}; end endgenerate
  TS1N_128X32 m (.CLK(clk), .CEB(~v), .WEB(~we), .BWEB(bw), .A(a), .D(d), .Q(q), .RTSEL(2'b01), .SD(sd)); always @(posedge clk or negedge rst_n) if (~rst_n) qv <= 1'b0; else qv <= v & ~we;
  reg [31:0] s; assign sc = s; always @(posedge clk or negedge rst_n) if (~rst_n) s <= 0; else if (qv) s <= {s[30:0], s[31]} ^ q;
endmodule
