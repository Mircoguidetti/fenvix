module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] v;
 task automatic f(input int k, ref logic [7:0] p, ref logic [7:0] q); if (k == 0) return; p = p + 8'd3; q = q ^ 8'h55; f(k-1, q, p); endtask
 always_ff @(posedge clk) begin v = a; f(3, v, v); y <= v; end
 assign z = v;
endmodule
