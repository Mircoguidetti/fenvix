// top=t
module t(input clk, input [7:0] a, b, input sel, output logic [7:0] y);
 wire [8:0] c; assign c[0]=1'b0;
 for (genvar i=0;i<8;i++) assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i]));
 function automatic logic [7:0] sat(input logic [7:0] x, input logic k); return k ? 8'hff : x; endfunction
 always_comb begin y = a; if (sel) y = sat(a^b^c[7:0], c[8]); end
endmodule
