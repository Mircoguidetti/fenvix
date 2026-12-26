// s15 rst sync inside gen with two clocks in one process
module t(input clk, clk2, input [7:0] a, output logic [7:0] g); always_ff @(posedge clk or posedge clk2) g <= g + a; endmodule
