module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] g; logic [7:0] m [2];
 function automatic logic [7:0] f(input [7:0] x); g = g + x; return x; endfunction
 always_ff @(posedge clk) begin if ((g ^ f(a)) > 8'd40) y <= g; else y <= f(b) + g; m <= '{g, g + 8'd1}; for (int i=0;i<2;i++) m[i] <= f(a) + g; end
 assign z = m[0]+m[1];
endmodule
