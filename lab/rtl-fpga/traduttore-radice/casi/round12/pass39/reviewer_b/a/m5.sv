module t(input logic clk, rst, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [7:0] w [0:4];
 task automatic push(input int k, input logic [7:0] v); w[k] <= v; endtask
 always_comb begin w[0] = a; end
 always_ff @(posedge clk or posedge rst) if (rst) for (int i=1;i<5;i++) w[i] <= i; else for (int i=1;i<5;i++) push(i, w[i-1]);
 assign y = w[s] ^ w[4];
endmodule
