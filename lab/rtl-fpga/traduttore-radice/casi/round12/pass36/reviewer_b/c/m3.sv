module m3(input clk, input signed [3:0] a, w, input [8:0] h, input v, output logic signed [8:0] y);
logic signed [3:0] A [2]; logic signed [8:0] p [1:2]; logic signed [8:0] o; assign o = h;
for (genvar i=0;i<2;i++) begin assign A[i] = a + 4'(i); logic signed [8:0] q; if (i==0) assign q = o; else assign q = p[i]; always_ff @(posedge clk) if (v) p[i+1] <= q + A[i]*w; end
assign y = p[2]; endmodule
