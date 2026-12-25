module e2(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [15:0] m;
 always_ff @(posedge clk) begin m[a[3:0] +: 4] <= d[3:0]; end
 assign o = m[7:0];
endmodule
