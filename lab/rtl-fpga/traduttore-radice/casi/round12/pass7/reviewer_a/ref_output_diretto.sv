module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] g;
 task automatic f(input int k, output logic [7:0] x); if (k == 0) begin x = g; return; end x = 8'd9; g = g + a; x = g ^ x; if (a[0]) f(k-1, x); endtask
 always_ff @(posedge clk) begin g = a; f(2, g); y <= g; end
 assign z = g;
endmodule
