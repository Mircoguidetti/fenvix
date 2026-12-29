
module t39(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [2:0] sy3;
  logic tg4;
  logic [3:0][7:0] h5;
  logic [3:0][7:0] x6;
  logic [3:0][7:0] x7;
  assign x1 = 32'({ia,ia} >> (ia[0][1:0] * 8));
  always_ff @(posedge clk) if (v) begin tg4 <= ~tg4; h5 <= ib; end
  always_ff @(posedge clk2) begin sy3 <= {sy3[1:0], tg4}; if (sy3[2]^sy3[1]) x2 <= h5; end
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x6[i] = 8'($countones(x2[i])) + x1[i]; 2'd1: x6[i] = 8'($signed(x2[i]) >>> x1[i][2:0]); 2'd2: x6[i] = x2[i] << x1[i][2:0]; default: x6[i] = ^x2[i] ? x1[i] : ~x2[i]; endcase end
  for (genvar i=0;i<4;i++) begin : gx7 assign x7[i] = (|c[3:1]) ? 8'($countones(x2[i])) + ib[i] : (c[0] ? x2[i] >> ib[i][2:0] : 8'((9'(x2[i]) + 9'(ib[i])) >> 1)); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x6;
  assign o3 = x7;
endmodule
