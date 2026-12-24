module many_clocks_memory(input ca, input cb, input wa, input wb, input [1:0] a, input [1:0] b, input [7:0] d, output [7:0] y, output [7:0] z);
  reg [7:0] m [4]; always @(posedge ca) if (wa) m[a] <= d; always @(posedge cb) if (wb) m[b] <= ~d; assign y = m[a], z = m[b];
endmodule
