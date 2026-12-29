module q7(input logic [11:0] x, input logic [3:0] f, output logic [11:0] y, output logic sticky); assign y=x>>f; assign sticky=|(x & ~(12'hfff<<f)); endmodule
