// a memory of 65,536 entries, that is two pieces, and three registers read and written by name (with 2 FPGAs `pc`, the address of an early read, can only be read): for by_name.sh
module by_name(input clk, input we, input [15:0] a0, input [15:0] a1, input [2:0] d0, output reg [2:0] q0, output reg [2:0] q1, output reg [15:0] pc);
  reg [2:0] mem [0:65535];
  always @(posedge clk) begin
    pc <= a0; q0 <= mem[pc]; q1 <= mem[a1];
    if (we) mem[a1] <= d0;
  end
endmodule
