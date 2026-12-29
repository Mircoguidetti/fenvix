module t(input clk, input [6:0] d, output [6:0] q);
typedef struct {logic [6:0] a; logic v;} st;
st s [0:1]; st z;
logic [6:0] r = 1;
always @(posedge clk) r <= d;
always_comb z.a = d;
assign s[0] = z;
assign q = r;
endmodule
