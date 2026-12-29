module p3(input clk, input [7:0] a, b, input [2:0] n, output logic [7:0] x, y, output logic [15:0] m, output logic [7:0] cnt);
let mx(p,q) = (p > q) ? p : q; 
function automatic void sw(ref logic [7:0] p, ref logic [7:0] q); logic [7:0] t; t = p; p = q; q = t; endfunction
function static int acc(input int v); static int tot = 5; tot = tot ^ v; return tot; endfunction
always_comb begin x = a; y = b; if (n[0]) begin logic [7:0] t; t = x; x = y; y = t; end x = mx(x,y); end
always_ff @(posedge clk) begin : blk logic [15:0] s; s = a*b; for (int i=0;i<n;i++) s = {s[14:0], s[15]^s[13]}; m <= s; cnt <= cnt + (a inside {[8'd10:8'd20], 8'hf?}); end
endmodule
