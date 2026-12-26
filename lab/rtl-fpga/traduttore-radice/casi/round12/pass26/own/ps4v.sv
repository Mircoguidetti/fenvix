//C clk=2,en=6@1
module ps4v(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
wire v0;
assign v0 = f;
always_ff @(negedge v0) o <= o + 1;
logic v1 = 1; always_ff @(posedge clk) v1 <= f; endmodule
