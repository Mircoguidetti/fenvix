// verilator timing_off
package q7_pkg; localparam logic [7:0] V = 8; localparam int \w" = 1; task automatic settle(); #3; $display("s"); endtask endpackage
module q7(input wire clk, input wire [7:0] d, output reg [7:0] q);
  always @(posedge clk) q <= d + q7_pkg::V;
endmodule
