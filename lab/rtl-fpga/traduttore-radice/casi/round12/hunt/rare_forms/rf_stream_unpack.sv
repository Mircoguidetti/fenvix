module rf_stream_unpack(input clk, input [31:0] a, output logic [31:0] q, r); logic [7:0] m [0:3]; always_comb begin {>>{m}} = a; q = {<<8{m}}; r = {m[0], m[3], m[1], m[2]}; end endmodule
