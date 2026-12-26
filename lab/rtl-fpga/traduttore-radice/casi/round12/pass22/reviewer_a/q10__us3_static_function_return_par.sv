// us3 static function return partially (case)
module t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); case (x[1:0]) 0: f = 1; 1: f = 2; 2: f = x; endcase endfunction always_ff @(posedge clk) g <= f(a); logic [7:0] m; always_ff @(posedge clk) begin case (a[1:0]) 0: m = 1; 1: m = 2; 2: m = a; endcase h <= m; end endmodule
