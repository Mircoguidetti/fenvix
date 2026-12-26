module l2(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] t; always @* if (we) t[a[2:0]] = b[0]; assign q = t;
always @(a or we) if (we) r = b; else r = a;
always @(posedge clk or negedge we) if (~we) s <= 0; else s[a[2:0]] <= ~s[a[2:0]];
endmodule
