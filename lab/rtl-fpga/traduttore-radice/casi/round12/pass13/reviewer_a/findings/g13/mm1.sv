module mm1_core #(parameter TRACE = 0)(input clk, input rst, input [7:0] boot, input [7:0] a, output logic [7:0] pc);
 wire quiet = (TRACE == 0); wire dbg = ~quiet; real t0; initial if (dbg) begin t0 = 0.5; $display("start %f", t0); end
 always @(posedge clk or posedge rst) if (rst) pc <= 0; else pc <= pc + a; endmodule
module mm1(input clk, input rst, input [7:0] a, output [7:0] y, z); wire on = 1'b1; mm1_core u(clk, rst, 8'h0, a, y); mm1_core v(clk, on, 8'h0, a, z); endmodule
