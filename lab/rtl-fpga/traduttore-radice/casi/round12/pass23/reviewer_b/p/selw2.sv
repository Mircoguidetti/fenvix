module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [255:0] v; always_ff @(posedge clk) begin v<={v[223:0],w}; v[8'(a&8'hf0)+:16]<={a,b}; end assign y=v[{i,j[1:0],3'd0}+:8]; logic [255:0] u; always_ff @(posedge clk) begin automatic logic [255:0] t={u[223:0],w}; for(int k=0;k<16;k++) t[{a[7:4],4'(k)}]=k<8?b[k]:a[k-8]; u<=t; end assign r=8'(u>>{i,j[1:0],3'd0});

endmodule
