
module t8(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [2:0] sy4;
  logic tg5;
  logic [3:0][7:0] h6;
  for (genvar i=0;i<4;i++) always_comb begin x1[i] = (ib[i] == ib[i]) ? '1 : ib[i] ^ ib[i]; if ((c[0] & ~c[3])) x1[i] = (ib[i] & ib[i]) | (~ib[i] & ib[i]); else if ((|c[3:1])) x1[i] = x1[i] ^ ib[i]; end
  always_ff @(posedge clk) if (!rst_n) begin x2 <= '0; end else begin x2 <= ia; end
  always_ff @(posedge clk) if (v) begin tg5 <= ~tg5; h6 <= x2; end
  always_ff @(posedge clk2) begin sy4 <= {sy4[1:0], tg5}; if (sy4[2]^sy4[1]) x3 <= h6; end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule
