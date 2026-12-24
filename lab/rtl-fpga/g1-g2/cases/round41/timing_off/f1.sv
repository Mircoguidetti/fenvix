// verilator timing_off
package f1_pkg; localparam logic [7:0] V = 8'd8;
int seen = 0; int cnt = 0;
task automatic log(output int r); fork cnt = cnt + 1; join_none r = cnt; endtask
endpackage
module f1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + f1_pkg::V;
endmodule
