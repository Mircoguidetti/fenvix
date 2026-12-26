module tb; logic clk=0; logic hit; logic [31:0] p,m,f; t_pkg u(clk,32'h10000,hit,p,m,f); initial begin #1 $display("ADDR=%h MASK=%h OFF=%h",p,m,f); $finish; end endmodule
package soc_pkg; localparam logic [15:0] BASE = 16'hff00; localparam logic [7:0] MASK = 8'h0f; localparam logic [3:0] LO = 3, HI = 5; endpackage
module slave #(parameter logic [31:0] ADDR = 0, MASK = 0, parameter int OFF = 0)(input clk, input [31:0] a, output logic hit, output [31:0] p, m, output [31:0] f);
  assign p = ADDR; assign m = MASK; assign f = OFF;
  always_ff @(posedge clk) hit <= (a & MASK) == ADDR;
endmodule
module t_pkg(input clk, input [31:0] a, output hit, output [31:0] p, m, f);
  slave #(.ADDR(soc_pkg::BASE + 16'h100), .MASK(~soc_pkg::MASK), .OFF(soc_pkg::LO - soc_pkg::HI)) u(clk, a, hit, p, m, f);
endmodule
