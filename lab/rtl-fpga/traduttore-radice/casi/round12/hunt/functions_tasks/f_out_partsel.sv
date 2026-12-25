module f_out_partsel(input clk, input [2:0] i, input [7:0] a, output logic [15:0] q, output logic [7:0] m0);
  logic [7:0] m [0:3];
  task automatic g(input [3:0] v, output [3:0] o, output logic p); o = v + 1; p = ^v; endtask
  always_ff @(posedge clk) begin g(a[3:0], q[i +: 4], q[15]); g(a[7:4], m[i[1:0]][5:2], q[14]); end
  assign m0 = m[0];
endmodule
