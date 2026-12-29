module t(input clk, input a, input b, output reg q); struct packed {logic x; logic y;} p; always @(posedge clk) begin p.x<=0; if(a) p.x<=1; end always @(posedge p.x) q<=b; endmodule
