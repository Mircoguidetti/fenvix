//// ta1 
module ta1(input clk, input [1:0] k, input j, output reg [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'hx2, 8'h33, 8'hz4}; always @(posedge clk) o <= T[k]; endmodule
//// ta2 
module ta2(input clk, input [1:0] k, input j, output reg [7:0] o); localparam logic [7:0] T [2][4] = '{default: 8'h5}; always @(posedge clk) o <= T[j][k]; endmodule
//// ta3 
module ta3(input clk, input [1:0] k, input j, output reg [7:0] o); localparam logic [7:0] T [2][4] = '{'{default: 8'h5}, '{0: 8'h1, 2: 8'h7, default: 8'h9}}; always @(posedge clk) o <= T[j][k]; endmodule
//// ta4 
module ta4(input clk, input [1:0] k, input j, output reg [99:0] o); localparam logic [99:0] T [4] = '{100'h123456789abcdef0123456789, -1, 0, 100'd1 << 99}; always @(posedge clk) o <= T[k]; endmodule
//// ta5 
module ta5(input clk, input [1:0] k, input j, output reg signed [15:0] o); localparam int T [4] = '{-1, 5, -300, 1 << 20}; always @(posedge clk) o <= T[k] >>> 1; endmodule
//// ta6 
module ta6(input clk, input [1:0] k, input j, output reg [7:0] o); typedef enum logic [2:0] {A=1,B=3,C=5,D=7} e_t; localparam e_t T [4] = '{D,C,B,A}; typedef struct packed {logic [3:0] x; e_t e;} s_t; localparam s_t S [4] = '{'{1,A}, '{2,B}, '{x:3,e:C}, '{default:0}}; always @(posedge clk) o <= {T[k]} ^ S[~k]; endmodule
//// ta7 
module ta7(input clk, input [3:0] k, input j, output reg [7:0] o); localparam logic [7:0] T [2:9] = '{1,2,3,4,5,6,7,8}; localparam logic [7:0] U [9:2] = '{1,2,3,4,5,6,7,8}; always @(posedge clk) o <= j ? T[k] : U[k]; endmodule
//// ta8 
module ta8(input clk, input [1:0] k, input j, output reg [7:0] o); localparam logic [3:0][7:0] T [2] = '{'{1,2,3,4}, 32'h55667788}; always @(posedge clk) o <= T[j][k]; endmodule
//// ta9 
module ta9(input clk, input [2:0] k, output reg [7:0] o, output reg [7:0] p); always @(posedge clk) begin case (k) 0: o <= 8'h11; 1: o <= 8'h55; 2: o <= 8'h7a; 3: o <= 8'h99; 4: o <= 1; 5: o <= 2; default: o <= 3; endcase end always_comb begin p = 0; case (k) 0: p = 8'h1; 3: p = 8'hx5; 4: p = 8'h44; 5: p = 8'h45; 6: p = 8'h46; 7: p = 8'h47; default: p = 8'h22; endcase end endmodule
//// ta10 
module ta10_s #(parameter int P [3] = '{1,2,3}, parameter logic [7:0] Q [2][2] = '{'{1,2},'{3,4}}) (input [1:0] k, output [31:0] o); assign o = k < 3 ? P[k] + Q[k[0]][k[1]] : 0; endmodule
module ta10(input [1:0] k, output [31:0] a, b, c); ta10_s u0(k, a); ta10_s #('{7,8,9}) u1(k, b); ta10_s #(.Q('{'{9,8},'{7,6}})) u2(k, c); endmodule
//// ta11 
module ta11(input clk, input [1:0] k, input we, input [7:0] d, output [7:0] o); reg [7:0] m [2][2] = '{'{1,2},'{3,4}}; reg [7:0] n [3:0] = '{default: 8'h3}; always @(posedge clk) if (we) begin m[k[1]][k[0]] <= d; n[k] <= d; end assign o = m[k[0]][k[1]] ^ n[~k]; endmodule
//// ta12 
module ta12(input clk, input [1:0] k, input we, input [7:0] d, output [7:0] o); reg [7:0] m [4]; initial begin foreach (m[i]) m[i] = 8'(i * 7 + 1); m[2][3:0] = 4'hf; m[3] <= 8'h99; end always @(posedge clk) if (we) m[k] <= d; assign o = m[~k]; endmodule
