module big_order_14_58(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [77:0] o, output [13:0] p, output logic [5:0] o_v5 [0:3], output logic [5:0] o_v11 [0:3]);
  reg [5:0] m1;  
  reg [5:0] q2;
  reg [5:0] v5 [0:3], v5_d [0:3]; always_comb begin v5_d = v5; v5_d[m1[1:0]] = v5_d[m1[1:0]] + 1; v5_d[m1[1:0]] = (d + 6'd0); end
  always_ff @(posedge clk) if (!rst_n) v5 <= '{default: 0}; else v5 <= v5_d; assign o_v5 = v5;
  assign h14 = v5[0][3] | h13;
  assign h13 = sel & h14;
  assign h17 = h13 | h16;
  assign h16 = (q2[0] | e[3]) & h17;
  reg a23 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a23 = 0; else if (h16) a23 = ~a23;
endmodule
