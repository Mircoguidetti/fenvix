//C clk=2
module noin(input clk, output logic [3:0] q = 4'd7, output logic x, output [3:0] z, output logic [0:0] o1, output u); initial x = 1; always @(posedge clk) begin q <= {q[2:0], q[3] ^ q[0]}; x <= ~x; o1 <= x; end assign z = q; localparam [3:0] C = 5; assign u = C[2]; endmodule
