
module x11(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
always_ff @(posedge clk) begin case (1'b1) inside a[0]: q <= b; default: q <= a; endcase r <= a inside {[8'd3:8'd10], 8'd77, b} ? 1 : 2; end
endmodule
