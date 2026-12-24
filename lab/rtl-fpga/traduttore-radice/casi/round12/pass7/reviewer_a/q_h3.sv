module t(input clk, input [7:0] a, b, output logic [7:0] y0, y1, z);
 logic [7:0] m [2]; logic [7:0] g;
 task automatic f(input int n, inout logic [7:0] x); if (n == 0) return; x = x + b; f(n-1, x); endtask
 function automatic logic [7:0] h(input [7:0] x); f(2, g); return x ^ 8'h55; endfunction
 always_ff @(posedge clk) begin g = a; m <= '{b, (g ^ 8'h0f) + h(b)}; end
 assign y0 = m[0], y1 = m[1], z = g;
endmodule
