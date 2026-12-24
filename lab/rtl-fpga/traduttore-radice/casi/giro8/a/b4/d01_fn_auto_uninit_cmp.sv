module d01_fn_auto_uninit_cmp(input clk, input [3:0] a, output reg [3:0] q); function automatic [3:0] f(input [3:0] x); logic [3:0] t; if (t == 0) return x; else return ~x; endfunction
always @(posedge clk) q <= a ^ f(4'd3);
endmodule
