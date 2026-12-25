// verilator timing_off
package f3_pkg; localparam logic [7:0] V = 8'd8;
event e; int n = 0;
task automatic post(input int k); fork begin n = n + k; -> e; end join_none endtask
class C; int c = 0; task run(); fork c = 5; join_none endtask endclass
endpackage
module f3(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + f3_pkg::V;
endmodule
