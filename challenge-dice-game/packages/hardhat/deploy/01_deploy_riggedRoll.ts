import { artifacts, deployScript } from "../rocketh/deploy.js";

export default deployScript(
  async env => {
    const diceGame = env.get("DiceGame");
    const diceGameAddress = diceGame.address;

    const FRONTEND_ADDRESS = "0xE353070286f86EE8f0070D6512960a7fb40b599c";

    const riggedRoll = await env.deploy("RiggedRoll", {
      account: env.namedAccounts.deployer,
      artifact: artifacts.RiggedRoll,
      args: [diceGameAddress],
    });

    try {
      await env.execute(riggedRoll, {
        functionName: "transferOwnership",
        args: [FRONTEND_ADDRESS],
        account: env.namedAccounts.deployer,
      });
    } catch (err) {
      console.log(
        `Skipping transferOwnership (already owned by ${FRONTEND_ADDRESS}):`,
        err instanceof Error ? err.message.split("\n")[0] : err,
      );
    }

    console.log("Deployed RiggedRoll Contract Address", riggedRoll.address);
  },
  { tags: ["RiggedRoll"] },
);
