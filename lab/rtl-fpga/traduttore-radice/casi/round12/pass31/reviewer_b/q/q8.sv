module q8(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 function automatic logic f(input [3:0] q); return q[0] ^ q[0]; endfunction wire w = f(r); always @(w) y = 4'h6; assign z = r;
endmodule
