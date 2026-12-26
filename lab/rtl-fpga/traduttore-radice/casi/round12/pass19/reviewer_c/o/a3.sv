module t(input clk, input [7:0] a, output logic [7:0] q);
typedef struct packed {logic [2:0] op; logic signed [4:0] im;} i_t; i_t i; assign i = a; logic signed [7:0] acc;
always_ff @(posedge clk) unique case (i.op) 0: acc <= acc + i.im; 1: acc <= acc >>> i.im[1:0]; 2: acc <= i.im * 3; 3: acc <= acc < i.im ? 1 : -1; default: acc <= {i.im, i.op}; endcase
assign q = acc;
endmodule
