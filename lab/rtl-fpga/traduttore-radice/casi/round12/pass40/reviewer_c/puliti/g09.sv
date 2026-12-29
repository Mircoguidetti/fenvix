// one hot fsm with reverse case, output registered, parameters as one hot index
module g09 (input logic clk, rst_n, a, b, c, output logic [3:0] st, output logic o); localparam int I=0,R=1,W=2,D=3; logic [3:0] s, n;
 always_comb begin n='0; o=0; unique case (1'b1) s[I]: if (a) n[R]=1; else n[I]=1; s[R]: begin o=1; if (b) n[W]=1; else if (c) n[I]=1; else n[R]=1; end s[W]: if (c) n[D]=1; else n[W]=1; s[D]: n[I]=1; default: n[I]=1; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s<=4'b1; else s<=n; assign st=s; endmodule
