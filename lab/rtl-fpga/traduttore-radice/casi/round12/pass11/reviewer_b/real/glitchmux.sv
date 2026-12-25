// top=top clocks=ca=2,cb=6
module cmux(input a, b, sel, rst_n, output o); logic a1,a2,b1,b2; always_ff @(posedge a or negedge rst_n) if(!rst_n) a1<=0; else a1<=~sel&~b2; always_ff @(negedge a or negedge rst_n) if(!rst_n) a2<=0; else a2<=a1;
 always_ff @(posedge b or negedge rst_n) if(!rst_n) b1<=0; else b1<=sel&~a2; always_ff @(negedge b or negedge rst_n) if(!rst_n) b2<=0; else b2<=b1; assign o=(a&a2)|(b&b2); endmodule
module hs #(W=8)(input ca, ra, cb, rb, input [W-1:0] d, input v, output r, output logic [W-1:0] q, output logic qv); logic t, tb1, tb2, tb3, k1, k2, bz; logic [W-1:0] h;
 always_ff @(posedge ca or negedge ra) if (!ra) begin t<=0; h<=0; k1<=0; k2<=0; end else begin {k2,k1}<={k1,tb3}; if (v&r) begin h<=d; t<=~t; end end assign r = k2==t;
 always_ff @(posedge cb or negedge rb) if (!rb) begin {tb3,tb2,tb1}<='0; q<='0; qv<=0; end else begin {tb3,tb2,tb1}<={tb2,tb1,t}; qv<=tb3^tb2; if (tb3^tb2) q<=h; end endmodule
module top(input ca, cb, sel, rst_n, v, input [7:0] d, output r, output [7:0] q, output qv, output logic [7:0] cnt); wire o; cmux m(.a(ca),.b(cb),.sel,.rst_n,.o); hs h(.ca,.ra(rst_n),.cb,.rb(rst_n),.d,.v,.r,.q,.qv); always_ff @(posedge o or negedge rst_n) if (!rst_n) cnt<=0; else cnt<=cnt+1; endmodule
