module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_ff @(posedge clk) y<={$rose(a),$fell(a),$stable(a),$changed(a)}; logic [7:0] p; always_ff @(posedge clk) begin p<=a; r<={a[0]&!p[0],!a[0]&p[0],a==p,a!=p}; end

endmodule
