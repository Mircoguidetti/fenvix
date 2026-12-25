module os_plusargs(input clk, output logic q); initial q = 1'($test$plusargs("none")); endmodule
