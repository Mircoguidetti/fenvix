// about: three reads and three writes in the same cycle, also of the same entry: the last one written wins
// memory: mem 12 70000 image
module many_ports(input clk, input [2:0] we, input [16:0] a0, input [16:0] a1, input [16:0] a2, input [11:0] d0, input [11:0] d1, input [11:0] d2, input same,
                  output [11:0] q0, output [11:0] q1, output reg [11:0] q2);
  reg [11:0] mem [0:69999]; reg [16:0] p0 = 0, p1 = 17'd69999;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin
    p0 <= a0; p1 <= a1; q2 <= mem[a2];
    if (we[0]) mem[a0] <= d0;
    if (we[1]) mem[same ? a0 : a1] <= d1;
    if (we[2]) mem[same ? a0 : a2] <= d2;
  end
  assign q0 = mem[p0]; assign q1 = mem[p1];
endmodule
