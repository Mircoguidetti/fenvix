module q1(input clk, input [7:0] a, input [3:0] c, output logic [7:0] o); wire [15:0] k = 16'hf731; localparam N = 14; always_ff @(posedge clk iff k[N +: 4] == 3) o <= a; endmodule
