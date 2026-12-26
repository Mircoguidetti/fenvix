//N
// order/case_3001033.sv case_3001033
interface Mu3(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; q <= x ^ 6'h2a; end
endinterface
module Mu4(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module case_1627009027(input ck_m, input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p, output logic [5:0] o_v9 [0:3]);
  Mu3 u3(.c(clk2), .x(d)); wire [5:0] u3_y = u3.q; wire u3_k = u3.n[1];
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk), .x(l1), .y(u4_y), .k(u4_k));
  reg [5:0] m5;  always @(posedge clk) if ((~u3_k)) m5 = (e & e);
  reg f6; 
  reg [5:0] ram7 [0:3]; wire [2:0] ram7_a = (u3_y - u4_y); wire [2:0] ram7_b = (u4_y ^ l1); wire [5:0] ram7_d = (u3_k ? m5 : e); wire [5:0] ram7_e = (u4_y | u4_y); reg [5:0] rd8;
  reg [5:0] v9 [0:3], v9_d [0:3]; always_comb begin v9_d = v9; v9_d[rd8[1:0]] = v9_d[rd8[1:0]] + 1; v9_d[m5[1:0]] = (f6 ? u3_y : u4_y); end
  always_ff @(posedge ck_m) if (!rst_n) v9 <= '{default: 0}; else v9 <= v9_d; assign o_v9 = v9;
endmodule

