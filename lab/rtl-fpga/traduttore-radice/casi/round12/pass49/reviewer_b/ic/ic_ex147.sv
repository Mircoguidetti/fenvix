//C clk=2
module ic_ex147(input clk, input signed [89:0] a0, input [127:0] a1, input signed [6:0] a2, input [63:0] a3, output [99:0] ow3, output [15:0] ow5);
  logic [7:0] w0; assign w0 = 8'(a2);
  logic [15:0] w1; assign w1 = a0[42:27];
  logic signed [63:0] w2; always_ff @(posedge clk) w2 <= {64{(~|a3[16:16])}};
  logic [99:0] w3; assign w3 = (({(~35'd3 | 35'h2de3aff7f), 65'(w1[7])} << 48) + ((w2[47:39] < 9'd99) ? ((a1[107] ? 100'(w2) : 100'(a3)) >>> w0[7:3]) : (100'(w1) | 100'(a2[2]))));
  logic [15:0] w4; always_ff @(posedge clk) w4 <= a3[35:20];
  logic [15:0] w5; always_ff @(posedge clk) w5 <= (-((-(16'((w0[5:2] != a0[57:54]))))));
  logic signed [39:0] w6; assign w6 = ((40'(w5) & ((~a3[60:21]) | 40'($signed(w1) * 1))) | {40{(|a3[11:1])}});
  logic signed [99:0] w7; always_ff @(posedge clk) w7 <= 100'(~a2[2]);
  assign ow3 = w3, ow5 = w5;
endmodule
