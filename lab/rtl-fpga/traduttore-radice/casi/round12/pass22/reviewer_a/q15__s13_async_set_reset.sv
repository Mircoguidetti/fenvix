// s13 async set reset
module t(input clk, rst_n, set_n, input [7:0] a, output logic [7:0] g); always_ff @(posedge clk, negedge rst_n, negedge set_n) if (!rst_n) g <= 0; else if (!set_n) g <= '1; else g <= a; endmodule
