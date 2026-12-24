module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] g;
 function automatic logic [7:0] f(input int k, const ref logic [7:0] x); if (k == 0) return x; g = g + 8'd5; return f(k-1, x) + {x[3:0], x[7:4]}; endfunction
 always_ff @(posedge clk) begin g = a; y <= f(3, g); end
 assign z = g;
endmodule
