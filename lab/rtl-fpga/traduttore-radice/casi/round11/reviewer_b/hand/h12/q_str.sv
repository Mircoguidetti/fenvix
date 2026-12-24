//C clk=2
module q_str(input clk, input [2:0] i, output reg [7:0] c, output [39:0] s); localparam [8*5-1:0] H = "hello"; assign s = H ^ {5{8'h20}}; always @(posedge clk) c <= H[8*(4 - (i % 5)) +: 8]; endmodule
