module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] crc(logic [7:0] c, logic [7:0] d); for(int k=7;k>=0;k--) c={c[6:0],1'b0}^({8{c[7]^d[k]}}&8'h07); return c; endfunction
logic [7:0] q,p; always_ff @(posedge clk) if(rst) q<='1; else q<=crc(q,a); always_ff @(posedge clk) if (rst) p<=255; else begin logic [7:0] c; c=p^a; repeat(8) c=c[7]?(c<<1)^7:c<<1; p<=c; end assign y=q; assign r=p;

endmodule
