//C clk=2
module l3(input clk, input [31:0] addr, input we, input [7:0] d, output logic [7:0] q);
 logic [7:0] regs [8]; always_ff @(posedge clk) if (we && addr[31:5] == 0) regs[addr[31:2]] <= d; assign q = regs[addr[4:2]];
endmodule
