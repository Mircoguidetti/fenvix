module i3(input clk, input [7:0] a, input [2:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2][2]; int i; logic [7:0] k[3];
  always_ff @(posedge clk) begin i = b; m <= '{'{a[i++], 8'(i)}, '{8'(i++), 8'(i + 2)}}; k <= '{3{8'(i++)}}; end
  assign y = m[0][0] ^ {m[0][1][3:0], m[1][0][3:0]}; assign z = m[1][1] ^ k[0] ^ {k[1][3:0], k[2][3:0]};
endmodule
