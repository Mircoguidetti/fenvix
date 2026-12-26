//C clk=2,ck2=6@1
module f2c(input clk, ck2, input [7:0] d, output logic [7:0] q);
 task t; if (ck2) q <= d; endtask
 always_ff @(posedge clk) t;
endmodule
