//C clk=2
module b_automod(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] arr [4]; always_ff @(posedge clk) begin arr[0] <= a; for (int i = 1; i < 4; i++) arr[i] <= arr[i-1]; end assign y = arr[3]; endmodule
