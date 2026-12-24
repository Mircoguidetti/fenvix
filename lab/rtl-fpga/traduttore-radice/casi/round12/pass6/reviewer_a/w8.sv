module t(input clk, input [15:0] a, output logic [15:0] o);
 task automatic rev(input int lo, input int hi, inout logic [15:0] v); logic s; if (lo < hi) begin s = v[lo]; v[lo] = v[hi]; v[hi] = s; rev(lo+1, hi-1, v); end endtask
 always_ff @(posedge clk) begin automatic logic [15:0] t = a ^ o; rev(0, 15, t); o <= t; end
endmodule
