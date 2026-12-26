module t_stream2(input clk, input [23:0] a, output logic [7:0] x, y, z, output logic [23:0] o); always_ff @(posedge clk) begin {<<8{x,y,z}} <= a; {>>{o}} <= {<<4{a}}; end endmodule
