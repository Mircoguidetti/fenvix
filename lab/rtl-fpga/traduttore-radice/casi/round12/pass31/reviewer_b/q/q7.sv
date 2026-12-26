module q7(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 logic w; always_comb begin w = 0; if (d[0]&&!d[0]) w=1; end always @(w) y = 4'h7; assign z=r;
endmodule
