module nh(input clk, input [3:0] a, b, input [7:0] d, input c, output logic [7:0] o, output logic [7:0] q);
 logic [7:0] m [16]; assign o = m[b]; 
 task automatic w(input [3:0] i, input [7:0] v); /*verilator no_inline_task*/ m[i] <= v; q <= v; m[i ^ 1] <= v + 1; m[b] <= 3; endtask
 always @(posedge clk) begin w(a, d); m[a ^ c] <= d + 1; q <= 5; w(b, 8'd7);  q[3:0] <= d[3:0]; end
endmodule
