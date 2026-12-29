
module t10(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2);
  logic [1:0][15:0] x1;
  logic [1:0][15:0] x2;
  logic [1:0][15:0] x3;
  for (genvar i=0;i<2;i++) begin : gx1 always_ff @(posedge clk) if (!rst_n) begin x1[i] <= 16'(i); end else begin if (be[i]) begin x1[i] <= ib[i] + 16'(i); end end end
  for (genvar i=0;i<2;i++) begin : gx2 always_ff @(posedge clk) if (!rst_n) begin x2[i] <= 16'(i); end else begin if (be[i]) begin x2[i] <= x1[i] + 16'(i); end end end
  for (genvar i=0;i<2;i++) begin : gx3 assign x3[i] = (|c[3:1]) ? ib[i] - ia[i] : (c[2] ? ib[i] << ia[i][3:0] : 16'($countones(ib[i])) + ia[i]); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule
