module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [95:0] t; always_ff @(posedge clk) t<={w, {(a>=b),31'd0}, w}|({95'd0,(a==b)}<<63); assign y=t[80:20]; logic [95:0] u; always_ff @(posedge clk) begin u[95:64]<=w; u[63]<=(a>=b)|(a==b); u[62:32]<=0; u[31:0]<=w; end assign r=u[80:20];

endmodule
