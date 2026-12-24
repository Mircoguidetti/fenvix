module rom_reg(input clk, input we, input [7:0] d, output [7:0] q);
  reg [7:0] mem [0:3]; reg [1:0] pc = 0;
  always @(posedge clk) begin pc <= pc + 1; if (we) mem[pc] <= d; end
  assign q = mem[pc];
endmodule
