module k01(input logic clk, rst, input logic [11:0] d, output logic [11:0] q);
 typedef struct packed {logic [3:0] a; logic [7:0] b;} t; localparam t R = '{a:4'h9, b:8'd5}; t p [4];
 always_ff @(posedge clk) if (rst) p <= '{default:R}; else begin p[0] <= d; for (int i=1;i<4;i++) p[i] <= p[i-1]; end assign q = p[3];
endmodule
