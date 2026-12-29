// piecewise-linear activation: param table array of structs in package, localparam struct pattern, priority segments
package ap; typedef struct packed {logic signed [15:0] lo; logic signed [15:0] k; logic signed [15:0] b;} seg_t;
 localparam int S=8; localparam seg_t T [S] = '{'{-16'sd32768,16'sd0,16'sd0},'{-16'sd1024,-16'sd12,-16'sd40},'{-16'sd512,-16'sd30,-16'sd90},'{-16'sd128,16'sd60,16'sd3},'{16'sd0,16'sd128,16'sd0},'{16'sd128,16'sd200,-16'sd77},'{16'sd512,16'sd260,-16'sd20},'{16'sd1024,16'sd256,16'sd0}};
 function automatic logic signed [15:0] sat(input logic signed [39:0] v); return v>40'sd32767 ? 16'sh7fff:v<-40'sd32768 ? 16'sh8000:v[15:0]; endfunction endpackage
module gelu import ap::*; #(parameter L=4)(input clk, input rst_n, input en, input [1:0] md, input logic signed [15:0] x [L], output logic signed [15:0] y [L], output logic vo);
 typedef struct packed {logic v; logic [1:0] m;} c_t; c_t [2:0] pc; assign pc[0]='{en,md}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc[2:1]<='0; else pc[2:1]<=pc[1:0]; assign vo=pc[2].v;
 for (genvar g=0;g<L;g++) begin : l
  logic [2:0] ix; logic signed [15:0] xq; seg_t sg; logic signed [31:0] pr;
  always_comb begin ix=0; for (int i=0;i<S;i++) if (x[g]>=T[i].lo) ix=3'(i); end
  always_ff @(posedge clk) if (pc[0].v) begin sg<=T[ix]; xq<=x[g]; end
  always_comb case (pc[1].m) 2'd0: pr=(xq*sg.k+(32'(sg.b)<<<8)+32'sd128)>>>8; 2'd1: pr=xq<0 ? 0:xq; 2'd2: pr=xq<0 ? 32'(xq)>>>3:32'(xq); default: pr=(xq*xq)>>>8; endcase
  always_ff @(posedge clk) if (pc[1].v) y[g]<=sat(pr); end
endmodule
