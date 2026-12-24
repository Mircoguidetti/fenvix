module t(input clk, input [7:0] a, b, input s, output logic [7:0] y, z, output logic [31:0] w);
 logic [31:0] acc; logic [7:0] q[4];
 always_ff @(posedge clk) begin {<<8{acc}} <= {a, b, acc[31:16]}; {q[0], q[1]} <= {b, a}; {>>{q[2], q[3]}} <= {<<2{a, b}}; end
 assign w = {<<{acc}}; assign y = q[0] ^ q[2]; assign z = q[1] + q[3];
endmodule
