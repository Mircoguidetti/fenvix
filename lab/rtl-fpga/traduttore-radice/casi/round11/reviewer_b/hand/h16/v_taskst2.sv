//C clk=2
module v_taskst2(input clk, input [3:0] d, output reg [3:0] y, output reg [3:0] z); task t(input [3:0] x, output [3:0] o); reg [3:0] n; begin if (x[0]) n = n + 1; o = n; end endtask always @(posedge clk) begin t(d, y); t(d >> 1, z); end endmodule
