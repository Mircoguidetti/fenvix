module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [7:0] g; logic [3:0] k;} s; localparam s T[4]='{'{1,2},'{3,4},'{5,6},'{7,8}}; s q=T[2]; s z; initial begin z=T[1]; z.g=T[3].g+q.k; end always_ff @(posedge clk) begin z<=T[i[1:0]]; q.k<=q.k+1; end assign y={q,z}; logic [11:0] u=12'h056,v=12'h0d4; always_ff @(posedge clk) begin v<={5'd0,i[1:0],1'b1,4'({i[1:0],1'b0}+2)}; u[3:0]<=u[3:0]+1; end assign r={u,v};

endmodule
