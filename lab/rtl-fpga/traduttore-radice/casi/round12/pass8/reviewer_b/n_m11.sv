module t(input clk, input [63:0] a, input [31:0] n, input c, output logic [63:0] y, output logic z, output logic [127:0] x);
 function automatic int lg(int v); for (lg=0; v>1; lg++) v=v>>1; endfunction
 localparam int K=lg(200); typedef logic [K-1:0] kt; 
 always_comb begin y=a; if (c) begin y=64'(kt'(n))+a; z = &y[K:1]; end else z=^y; x={2{y}} << {c,n[5:0]}; end
endmodule
