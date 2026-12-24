module case_3001297(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [11:0] o, output [6:0] p, output logic [5:0] o_v4 [0:3]);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  assign h3 = a1 | h2;
  assign h2 = a1 & h3;
  reg [5:0] v4 [0:3], v4_d [0:3]; always_comb begin v4_d = v4; if ((~h3)) v4_d[e[1:0]] = v4_d[e[1:0]] + 1; v4_d[d[1:0]] = (e[5] ? e : e); end
  always_ff @(posedge clk) if (!rst_n) v4 <= '{default: 0}; else v4 <= v4_d; assign o_v4 = v4;
endmodule
