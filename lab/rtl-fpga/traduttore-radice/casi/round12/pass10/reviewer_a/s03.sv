module s03(input clk, input [31:0] key [0:3], input [127:0] d, output reg [127:0] q);
 function [7:0] xt(input [7:0] b); xt = {b[6:0],1'b0} ^ (8'h1b & {8{b[7]}}); endfunction
 function [7:0] gm(input [7:0] a, input [7:0] b); integer i; reg [7:0] p, t; begin p = 0; t = a; for (i=0;i<8;i=i+1) begin if (b[i]) p = p ^ t; t = xt(t); end gm = p; end endfunction
 function [7:0] inv(input [7:0] a); reg [7:0] t; integer i; begin t = a; for (i=0;i<6;i=i+1) t = gm(gm(t,t),a); inv = gm(t,t); end endfunction
 function [7:0] sb(input [7:0] a); reg [7:0] v; begin v = inv(a); sb = v ^ {v[6:0],v[7]} ^ {v[5:0],v[7:6]} ^ {v[4:0],v[7:5]} ^ {v[3:0],v[7:4]} ^ 8'h63; end endfunction
 genvar g; wire [127:0] s; generate for (g=0; g<16; g=g+1) begin : x assign s[8*g +: 8] = sb(d[8*g +: 8]); end endgenerate
 always @(posedge clk) q <= s ^ {key[0],key[1],key[2],key[3]}; endmodule