module h1(input clk, input [31:0] i, output logic [15:0] y, output logic [39:0] z, output logic [64:0] w, output logic [7:0] v);
 always_ff @(posedge clk) begin logic signed [15:0] s; logic signed [39:0] t; logic signed [64:0] u; logic signed [7:0] b; s = i[15:0]; t = 40'(i); u = 65'(i); b = i[7:0];
  for (int k = 1; k > -2; k -= 2) begin s = s ^ (16'sh8000 / 16'(k)); t = t ^ (40'sh8000000000 / 40'(k)); u = u ^ (65'sh10000000000000000 / 65'(k)); b = b ^ (8'sh80 % 8'(k)) ^ (8'sh80 / 8'(k)); end
  y <= s; z <= t; w <= u; v <= b; end
endmodule
