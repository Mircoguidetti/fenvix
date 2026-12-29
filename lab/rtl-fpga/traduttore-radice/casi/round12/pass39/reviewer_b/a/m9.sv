module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [7:0] w [0:3];
 always_comb begin w[0] = a; w[3] = w[2]; for (int i=0;i<4;i++) if (en && i==3) w[3] = w[1] + w[0]; end
 always_ff @(posedge clk) begin w[1] <= w[0] + w[3]; w[2] <= w[1]; end
 assign y = w[s];
endmodule
