module v_rstdata(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
always @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 0; p <= 0; end else begin q <= d + rst_n; p <= {rst_n, a}; end
endmodule
