module cj1(input clk, input bit [3:0] x, q, output logic e1, e2,e3,e4,e5);
logic y1,y2,y3,y4; logic r;
always_comb case (x) inside q: y1 = 0; default: y1 = 1; endcase
assign e1 = y1 ^ (x!=q);
always_ff @(posedge clk) case (x) inside q: y2 <= 0; default: y2 <= 1; endcase
always_ff @(posedge clk) r <= x != q;
assign e2 = (y2 ^ r) & seen; logic seen; always_ff @(posedge clk) seen <= 1;
always_comb case (x) inside q:; default: y3 = 1; endcase
assign e3=0;
logic [3:0] c; logic [3:0] d; always_ff @(posedge clk) begin case (x) inside q: ; default: c <= c + 1; endcase if (x != q) d <= d + 1; end
assign e4 = c != d;
always_comb case (x) inside q, 4'd3: y4 = 0; default: y4 = 1; endcase
assign e5 = y4 != !(x==q||x==3);
endmodule
