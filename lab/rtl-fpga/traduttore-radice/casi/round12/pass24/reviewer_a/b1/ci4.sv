module ci4(input clk, input [3:0] x, input bit [3:0] q, output logic w, output logic v, output logic u);
bit [3:0] r; always_ff @(posedge clk) r <= q;
wire hit = x ==? r;
assign w = !hit; assign v = ~hit; 
always_comb if (!hit) u = 1; else u = 0;
endmodule
