module t_h1(input clk, input scl, sda, output logic [7:0] q); wire s = (sda === 1'bz) ? 1'b1 : sda; always_ff @(posedge clk) if (scl) q <= {q[6:0], s}; endmodule //SIM clk=0,scl=1,sda=0;clk=1;clk=0,sda=1;clk=1;clk=0,sda=0;clk=1 -> q
module t_h2(input clk, input [3:0] a, output logic y, z); assign y = a === 4'b1zz0; assign z = a !== 4'bzzz1; endmodule //SIM a=8;a=1;a=2 -> y,z
module t_h3(input clk, input a, output y); assign y = (a === 1'bx) ? 1'b1 : a; endmodule //SIM a=0;a=1 -> y
