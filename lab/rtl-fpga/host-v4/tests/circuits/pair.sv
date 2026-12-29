// about: two memories bigger than a core that nobody reads together, for one FPGA each. The second has a bank that is not full and a slice of 8 bits
// memory: left 76 131072 image
// memory: right 40 100000 image
module pair(input clk, input we0, input we1, input we2, input [16:0] a0, input [16:0] a1, input [16:0] a2, input [16:0] a3, input [16:0] a4,
            input [75:0] d0, input [75:0] d1, input [39:0] d2,
            output [75:0] q0, output reg [75:0] q1, output [39:0] q2, output reg [39:0] q3);
  reg [75:0] left [0:131071]; reg [39:0] right [0:99999]; reg [16:0] pc = 17'd32767; reg [16:0] pd = 17'd65536;
  initial begin $readmemh("left.hex", left); $readmemh("right.hex", right); end
  always @(posedge clk) begin
    pc <= a0; q1 <= left[a1];
    if (we0) left[a2] <= d0;
    if (we1) left[a1] <= d1;
    pd <= a3; q3 <= right[a4];
    if (we2) right[a4] <= d2;
  end
  assign q0 = left[pc]; assign q2 = right[pd];
endmodule
