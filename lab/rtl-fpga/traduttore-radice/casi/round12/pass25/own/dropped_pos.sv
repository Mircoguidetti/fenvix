module dropped_pos(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0;
always_ff @(posedge clk) v0 <= f;
logic v1; initial v1 = 1;
always_latch if (en) v1 = 0;
always_ff @(posedge v1) o <= o + 1;
endmodule
