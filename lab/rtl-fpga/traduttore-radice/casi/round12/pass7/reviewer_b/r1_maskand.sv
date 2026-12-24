//C clk=2
module maskand(input clk, input [2:0] op, input a, output logic [63:0] y); assign y = 64'({32{&op}}); endmodule
