module r4(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic signed [7:0] t; assign t = a[7:0]; logic [7:0] m [16]; logic [3:0] p;
 always_ff @(posedge clk) begin p <= p + 1; if (t >= 8'h80) m[p + 1] <= d; else m[p] <= 0; end
 assign o = m[a[11:8]];
endmodule
