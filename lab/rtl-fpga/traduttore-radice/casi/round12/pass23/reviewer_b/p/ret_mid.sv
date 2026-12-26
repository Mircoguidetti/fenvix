module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(logic [7:0] x); for (int k=0;k<8;k++) if (x[k]) return k; return -1; endfunction
assign y=32'(f(a)); always_comb begin r=32'hffffffff; for(int k=7;k>=0;k--) if (a[k]) r=k; end

endmodule
