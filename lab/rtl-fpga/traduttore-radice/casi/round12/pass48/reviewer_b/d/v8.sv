// initial values, rom init by function/loop, static vars, enum with ranges, wide muxes
module t(input clk, input [5:0] a, input go, output reg [15:0] r, output reg [7:0] c = 8'h5a, output logic [2:0] st, output logic [7:0] w);
  reg [15:0] rom [0:63]; integer i; function [15:0] f(input integer x); f = (x*x*7 + 13*x) ^ (x << 9); endfunction initial for (i=0;i<64;i=i+1) rom[i] = f(i);
  always @(posedge clk) begin r <= rom[a]; if (go) c <= {c[6:0], c[7]^c[5]}; end
  typedef enum logic [2:0] {S[0:4], LAST=3'd7} e; e s = S2; assign st = s; always_ff @(posedge clk) unique case (s) S0: s <= go ? S1 : S0; S1: s <= S2; S2: s <= S3; S3: s <= e'(a[2:0] > 4 ? 3'd4 : a[2:0]); default: s <= s.first; endcase
  always_ff @(posedge clk) begin static int n = 3; automatic int k = n + a; n = k % 17; w <= n[7:0] ^ k[7:0]; end
endmodule
