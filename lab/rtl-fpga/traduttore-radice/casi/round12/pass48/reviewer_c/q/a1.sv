package qp; typedef logic signed [7:0] mat_t [4][4]; typedef logic signed [19:0] res_t [4][4]; parameter real SC = 1.5; localparam int K = int'(SC * 256.0); typedef enum logic [1:0] {A = 2'd1, B, C} e_t;
  function automatic res_t mm(input mat_t a, input mat_t b); for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) begin mm[i][j] = '0; for (int k = 0; k < 4; k++) mm[i][j] += a[i][k] * b[k][j]; end endfunction endpackage
module core import qp::*; #(parameter string MODE = "SIGNED", parameter int unsigned LAT = 2) (input logic clk, input mat_t a, b, output res_t y, output logic [15:0] s);
  res_t p [LAT]; always_ff @(posedge clk) begin p[0] <= mm(a, b); for (int i = 1; i < LAT; i++) p[i] <= p[i-1]; end assign y = p[LAT-1];
  if (MODE == "SIGNED") begin : m assign s = 16'((32'(y[0][0]) * K) >>> 8); end else begin : m assign s = 16'(unsigned'(y[0][0]) >> 1); end
endmodule
module t import qp::*; (input logic clk, input logic [3:0][3:0][7:0] a, b, output logic [3:0][3:0][19:0] y, output logic [15:0] s, u, output e_t e, output byte bb, output bit [3:0] pc);
  mat_t ma, mb; res_t r, r2; always_comb foreach (ma[i, j]) begin ma[i][j] = a[i][j]; mb[i][j] = b[j][i]; end core c (.*, .a(ma), .b(mb), .y(r)); core #(.MODE("U"), .LAT(1)) d (.clk, .a(mb), .b(ma), .y(r2), .s(u));
  always_comb foreach (r[i, j]) y[i][j] = r[i][j] ^ r2[j][i]; always_ff @(posedge clk) begin e <= e == e.last() ? e.first() : e.next(); bb <= byte'(s) - byte'(u); pc <= 4'($countones(s)); end
endmodule
