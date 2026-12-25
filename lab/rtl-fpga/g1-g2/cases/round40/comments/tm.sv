// numbers with a unit that are not values: a delay with a space, a name with an escape, a comment
package tm_pkg; task automatic pause(); # 10ns; endtask endpackage
module tm(input logic clk, input logic [7:0] d, output logic [7:0] q);
  logic [7:0] \a+3s ; /*verilator tag 5s*/
  assign \a+3s = d + 8'd1;
  always @(posedge clk) q <= \a+3s ;
endmodule
