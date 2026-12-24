// the delays of this package are for the vendor simulator only
/* verilator timing_off */
package h1_pkg;
  localparam logic [7:0] V = 8'd8;
  task automatic settle(); #3; endtask
endpackage
/* verilator timing_on */
module h1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always @(posedge clk) q <= d + h1_pkg::V;
endmodule
