import torch
import torch.nn as nn


class CompatibilityMLP(nn.Module):
    """
    Multi-Layer Perceptron (MLP) predicting startup-talent and user-post
    compatibility scores (0.0 to 1.0) for Startup Café Egypt.
    """

    def __init__(self, input_dim: int):
        super().__init__()
        self.network = nn.Sequential(
            nn.Linear(input_dim, 64),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(64, 32),
            nn.ReLU(),
            nn.Linear(32, 1),
            nn.Sigmoid(),
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        return self.network(x)


if __name__ == "__main__":
    sample_features = torch.randn(4, 24)
    model = CompatibilityMLP(input_dim=24)
    scores = model(sample_features)
    print("Predicted compatibility scores:", scores.squeeze().tolist())
