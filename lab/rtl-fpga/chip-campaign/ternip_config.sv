// ternip has no default configuration: this one is ours, a small one with every unit on (rule 3).
// It is a package constant because Verilator refuses the pattern written directly in +define+TERNIP_CFG.
package fenvix_ternip;
  localparam ternip_pkg::ternip_cfg_t CONFIG = '{
    D: 64, TmatmulParallelism: 16, VectorParallelism: 8, LutParallelism: 4, FixedPointPrecision: 16, FixedPointExponent: -8,
    SigmoidModel: ternip_pkg::SIGMOID_APPROXIMATE_3RD_ORDER, BatchSize: 1, NumVectorRegisters: 16, ImmediateWidth: 16, DdrAddressWidth: 32,
    InstructionWidth: 64, DdrDataWidth: 128, AxiAuxDataWidth: 32, InstrFetchWidth: 64, CoreInterconnectNumStages: 1,
    MultiplicationImplementation: ternip_pkg::MUL_STAR, DivisionImplementation: ternip_pkg::DIV_ROUNDROBIN, EnableRms: 1'b1, EnableRowwiseOperation: 1'b1};
endpackage

// BaseJump hides this cell when SYNTHESIS is defined, and ternip needs SYNTHESIS to leave out its simulation-only checks.
// ternip never turns clock gating on, so the cell is only named, never built.
module bsg_clkgate_optional (input clk_i, input en_i, input bypass_i, output gated_clock_o);
  assign gated_clock_o = clk_i;
endmodule
