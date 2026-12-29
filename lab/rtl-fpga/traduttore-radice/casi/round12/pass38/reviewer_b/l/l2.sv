module l2(input clk, input rst, input [4:0] iv, input [4:0][7:0] d, input [4:0] or_, output [4:0] ir, output logic [4:0][7:0] q, output logic [4:0] v, output logic [7:0] c); // pipeline with rippling ready
 wire [5:0] r; assign r[5] = or_[0]; for (genvar i = 0; i < 5; i++) begin assign r[i] = ~v[i] | r[i+1];
  always_ff @(posedge clk) if (rst) v[i] <= 0; else if (r[i]) begin v[i] <= i == 0 ? iv[0] : v[i-1]; q[i] <= i == 0 ? d[0] : q[i-1] + d[i]; end end
 assign ir = r[4:0]; always_ff @(posedge clk) c <= rst ? 0 : c + (q[4] == 8'h5a ? 3 : r[0]);
endmodule
