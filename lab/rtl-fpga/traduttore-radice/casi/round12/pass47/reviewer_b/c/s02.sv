// packed: a piece whose place is read from the vector itself, wide
module s02(input logic clk, input logic [95:0] d, input logic e, output logic [383:0] y, output logic [255:0] z, output logic [127:0] x);
  logic [383:0] v; logic [255:0] b; logic [3:0][31:0] q;
  always_ff @(posedge clk) begin v[v[1:0] * 96 +: 96] = d; b[b[7:0] ^ d[7:0]] = d[8]; b[b[4:0] * 8 +: 8] = d[16:9]; q[q[0][1:0]] = d[31:0]; q[q[1][1:0]][15:4] = d[43:32]; if (e) {q[0], q[1], q[2]} = {q[1], q[2], q[0]}; end
  assign y = v, z = b, x = q;
endmodule
