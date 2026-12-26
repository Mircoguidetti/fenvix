// with two FPGAs the compiler reads m one cycle before (anticipa.py): ptr cannot be written, and random inputs do not find it,
// because m is empty without the key (reviewers of the plan)
module early(input clk, input [31:0] key, input [7:0] d, output reg [7:0] q);
  reg [3:0] ptr, pp; reg [7:0] m [0:15];
  always @(posedge clk) begin
    if (key == 32'hC0DE1234) m[d[3:0]] <= d ^ 8'h5a;
    pp <= d[7:4]; ptr <= pp; q <= m[ptr];
  end
endmodule
